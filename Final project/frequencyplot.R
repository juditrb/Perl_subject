
# Load necessary library
#install.packages("ggplot2")
library(ggplot2)

# Load the data from the CSV file
transcripts_data <- read.csv("/Users/juditroca/Documents/Perl/JuditRoca/output23.csv")

# Plotting a histogram of size variations
histogram_plot <- ggplot(transcripts_data, aes(x = Size_Variation)) + 
  geom_histogram(binwidth = 1, fill="blue", color="black") +
  theme_minimal() +
  labs(title="Distribution of Transcript Size Variations", 
       x="Size Variation", 
       y="Frequency")

# Display the histogram plot
print(histogram_plot)

# Plotting a boxplot of size variations by gene
boxplot_plot <- ggplot(transcripts_data, aes(x = Gene_ID, y = Size_Variation)) + 
  geom_boxplot() +
  theme_minimal() +
  labs(title="Size Variation by Gene", 
       x="Gene ID", 
       y="Size Variation")

# Display the boxplot
print(boxplot_plot)

# Saving the plots as image files
ggsave("histogram_size_variation.png", plot = histogram_plot, width = 10, height = 8)
ggsave("boxplot_size_variation.png", plot = boxplot_plot, width = 10, height = 8)


# Load necessary libraries
library(ggplot2)

# Read the data from the CSV file
data <- read.csv("/Users/juditroca/Documents/Perl/JuditRoca/output23.csv")

# Create a density plot
ggplot(data, aes(x = Size_Variation)) + 
  geom_density(fill="blue", alpha=0.5) +
  labs(title = "Density Plot of Long-Short Differences",
       x = "Size Variation",
       y = "Density") +
  theme_minimal()

# Load necessary libraries
library(ggplot2)

# Read the data from the CSV file
data <- read.csv("/Users/juditroca/Documents/Perl/JuditRoca/output23.csv")

# Filter the data to include only size variations up to 100,000
filtered_data <- subset(data, Size_Variation <= 50000)

# Create a density plot for the filtered data
ggplot(filtered_data, aes(x = Size_Variation)) + 
  geom_density(fill="blue", alpha=0.5) +
  labs(title = "Density Plot of Long-Short Differences (Up to 50000)",
       x = "Size Variation",
       y = "Density") +
  theme_minimal()

ggplot(filtered_data, aes(x = Size_Variation)) + 
  geom_histogram(bins = 30, fill="blue", color="black", alpha=0.7) +
  labs(title = "Histogram of Size Differences (Up to 50000)",
       x = "Size Difference",
       y = "Frequency") +
  
  theme_minimal()
# Assuming you have another variable like 'Gene_Expression'
# Assuming you have another variable like 'Gene_Expression'
ggplot(filtered_data, aes(x = Gene_ID, y = Size_Variation)) +
  geom_point(color = "blue", alpha = 0.6) +
  labs(title = "Scatter Plot of Size Differences vs. Gene ID",
       x = "Gene ID",
       y = "Size Difference") +
  theme_minimal()

library(ggplot2)

# Tu código ggplot
ggplot(filtered_data, aes(x = Size_Variation)) + 
  geom_histogram(bins = 30, fill="blue", color="black", alpha=0.7) +
  labs(title = "Histogram of Size Differences (Up to 50000)",
       x = "Size variation",
       y = "Frequency") +
  scale_y_continuous(breaks = seq(0, 8000, by = 500)) +  # Ajusta según tus necesidades
  theme_minimal()


library(ggplot2)

ggplot(filtered_data, aes(x = log(Size_Variation))) + 
  geom_histogram(bins = 30, fill="blue", color="black", alpha=0.7) +
  labs(title = "Histogram of Log Size Differences",
       x = "Log of Size Difference",
       y = "Frequency") +
  theme_minimal()

library(dplyr)
library(ggplot2)

# Filtrar valores no adecuados
filtered_data <- filtered_data %>% filter(Size_Variation > 0)

# Gráfico
ggplot(filtered_data, aes(x = log(Size_Variation))) + 
  geom_histogram(bins = 30, fill="blue", color="black", alpha=0.7) +
  labs(title = "Histogram of Log Size Differences",
       x = "Log of Size Difference",
       y = "Frequency") +
  theme_minimal()
# Ajustar valores (añadir una pequeña cantidad)
filtered_data$Size_Variation_Adjusted <- filtered_data$Size_Variation + 0.1

library(ggplot2)

ggplot(filtered_data, aes(x = log(Size_Variation))) + 
  geom_histogram(bins = 30, fill="blue", color="black", alpha=0.7) +
  labs(title = "Histogram of Log Size Differences",
       x = "Log of Size Difference",
       y = "Frequency") +
  scale_y_continuous(breaks = seq(min(filtered_data$Size_Variation), 
                                  max(filtered_data$Size_Variation), 
                                  by = 3000)) +
  theme_minimal()

# Read the data from the CSV file
data <- read.csv("/Users/juditroca/Documents/Perl/JuditRoca/output23.csv")

# Ensure that Size_Variation contains only positive values
data <- subset(data, Size_Variation > 0)

# Filter the data to include only size variations up to 100,000
filtered_data <- subset(data, Size_Variation <= 50000)

# Apply logarithmic transformation
filtered_data$log_Size_Variation <- log(filtered_data$Size_Variation)

# Create a density plot for the logarithm of the filtered data
ggplot(filtered_data, aes(x = log_Size_Variation)) + 
  geom_density(fill="blue", alpha=0.5) +
  labs(title = "Density Plot of Log of Long-Short Differences (Up to 50000)",
       x = "Log of Size Variation",
       y = "Density") +
  theme_minimal() +
  scale_y_continuous(breaks = seq(0, 1, by = 0.1), limits = c(0, 1))


# Read the data from the CSV file
data <- read.csv("/Users/juditroca/Documents/Perl/JuditRoca/output23.csv")

# Create a histogram for the long-short difference
ggplot(data, aes(x = Long_Short_Difference)) +
  geom_histogram(binwidth = 500, fill = "blue", color = "white", alpha = 0.7) +
  labs(title = "Histogram of Long-Short Differences",
       x = "Long-Short Difference",
       y = "Frequency") +
  theme_minimal()

# Read the data from the CSV file
data <- read.csv("/Users/juditroca/Documents/Perl/JuditRoca/output23.csv")

# Create a density plot for the long-short difference
ggplot(data, aes(x = Long_Short_Difference)) +
  geom_density(fill = "blue", alpha = 0.7) +
  labs(title = "Density Plot of Long-Short Differences",
       x = "Long-Short Difference",
       y = "Density") +
  theme_minimal()



# Load the ggplot2 package
library(ggplot2)

# Read the data from the CSV file
data <- read.csv("/Users/juditroca/Documents/Perl/JuditRoca/output23.csv")

# Create a histogram for your variable of interest
# Replace 'your_variable_name' with the actual column name in your dataset
ggplot(data, aes(x = your_variable_name)) +
  geom_histogram(binwidth = 1, fill = "blue", color = "black") +
  labs(title = "Histogram of Your Variable",
       x = "Your Variable",
       y = "Frequency") +
  theme_minimal()

